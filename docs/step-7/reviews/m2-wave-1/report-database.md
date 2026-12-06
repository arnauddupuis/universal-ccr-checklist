## Report: M2 wave 1, the database task

I built the database task. `tools/check.sh` passes in my worktree, run from a clean state, and the work is committed on my branch.

### tools/check.sh
I deleted the generated files first (`lib/data/db/app_database.g.dart` and `test/data/db/generated/`), then ran it. Last lines:
```
== analysis, infos and warnings are fatal
No issues found! (ran in 0.8s)
== unit and widget tests, none skipped or left out without its name in tools/skipped-tests-allowed.txt
00:11 +537 ~1: All tests passed!
== coverage, with nothing hidden from it inside a source file
coverage: 1370 of 1377 lines = 99.49% (minimum 85%), 40 files under lib/, 7 excluded
== integration tests on the Linux target
00:03 +2: All tests passed!
PASS
```
Exit code 0. The Linux integration tests ran inside it. Two earlier runs failed on one analyser info, an HTML doc comment in `test/data/immutability_test.dart`. I fixed it before the passing run.

### python3 -I tools/gate.py M2 (exit 1, as the brief expected)
```
M2 PLAT-07: NOT PROVEN
M2 DATA-04: NOT PROVEN
M2 DATA-05: 1 test file(s): test/data/db/local_database_test.dart
M2 MOD-01a: 1 test file(s): test/data/db/local_database_test.dart
M2 MOD-01b: 1 test file(s): test/data/db/local_database_test.dart
M2 MOD-02a: 1 test file(s): test/data/db/local_database_test.dart
M2 MOD-02b: 1 test file(s): test/data/db/local_database_test.dart
M2 MOD-03 / MOD-04 / MOD-05 / FIELD-01 / FIELD-02 / FIELD-03 / FIELD-08: NOT PROVEN
M2 CELL-21: 1 test file(s): test/data/db/local_database_test.dart
M2 CHK-37: 2 test file(s): test/data/immutability_test.dart, test/data/migration_test.dart
M2: 16 requirements, 9 not proven
```
- **Named by my tests:** DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37 and CHK-14. Each is written next to its quoted sentence of REQUIREMENTS.md. CHK-14 is a requirement of M7 in the coverage table (it does not count for M2's gate); `docs/step-7/gates.md` gives M2 its first proof.
- **The other task's:** MOD-03, MOD-04, MOD-05, FIELD-01, FIELD-02, FIELD-03, FIELD-08.
- **Nobody's in this wave:** PLAT-07 (offline first) and DATA-04 (data types taken from `input_data`). The main session needs to give them to a task.

### Git
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_99638254-8b2-1`
- Branch: `worktree-wf_99638254-8b2-1`
- Started from: `411b95f60f8a782f49970682bfba7b4646a2b40b`, equal to `main` at the start.
- Ended on: `4f60c44`, after `2e345e8`.
- `git status --short`: empty.

### Files
- **New:**
  - `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_99638254-8b2-1/lib/data/db/schema.drift` (the schema)
  - `lib/data/db/local_database.dart` (the `LocalDatabase` interface; it imports no drift)
  - `lib/data/db/drift_local_database.dart`
  - `lib/data/db/open_local_database.dart` (`openLocalDatabase(File, {temporaryDirectory, now})`, `configureConnection`, `databaseFileName`)
  - `lib/data/db/manufacture_date.dart`
  - `lib/data/db/app_database.dart`
  - `build.yaml`
  - `drift_schemas/app_database/drift_schema_v1.json`
  - `test/data/db/{local_database_test,schema_test}.dart`, `test/data/db/support.dart` (invented fixtures)
  - `test/data/immutability_test.dart`, `test/data/migration_test.dart`
  - `docs/step-7/database.md`
- **Changed:**
  - `pubspec.yaml` and `pubspec.lock`: added drift 2.35.4, sqlite3 3.9.2, and as dev dependencies drift_dev 2.35.3 and build_runner 2.17.1.
  - `.gitignore`: `/lib/data/db/*.g.dart` and `/test/data/db/generated/`.
  - `tools/check.sh`: one new step, "the database", placed after the packages step and before format.
  - `tools/coverage-exclusions.txt`: `^lib/data/db/.*\.g\.dart$`.

### What was built
- **The file and its connection:** one SQLite file, through drift on the SQLite shipped by package:sqlite3, opened in a background isolate. Every connection sets WAL, `synchronous = FULL`, `foreign_keys = ON` and `recursive_triggers = ON` (storage.md, sections 2 and 3). A test reads them back after a reopen.
- **The schema, version 1:** every table is STRICT, and a test fails on any column that is not INTEGER or TEXT. The tables are models, `model_cell_counts`, `model_hardware_options`, units, `unit_hardware_options`, `cell_types`, `cell_type_levels` (with an `edited` flag), cells (manufacture date `YYYY-MM` or `YYYY-MM-DD`; it and the installation date may be empty, and the R2 date is not filled), `checklist_definitions` (the body is JSON text that this layer does not read), runs, answers, `answer_values` and `recorded_warnings`, plus a view `battery_values`. Numbers are a scaled integer plus its scale, and a test checks that 1.50 comes back as 1.50.
- **Triggers:** every run table (runs, answers, `answer_values`, `recorded_warnings`) has a BEFORE INSERT, a BEFORE UPDATE and a BEFORE DELETE trigger. They refuse any change to a completed or aborted run, including a replace through the id or through the unique subject of a value.
  - There is no bypass, and `database.md` says so.
  - The test finds the run tables from the foreign keys in the file. It tries update, delete, `INSERT OR REPLACE`, `REPLACE`, `UPDATE OR REPLACE`, new rows and rows moved into a closed run. It does this from a second connection, with recursive triggers off and on, and through every write method of the layer, also after a close and reopen.
  - A second test shows that the trigger check fails when a run table is added without triggers or when one trigger is dropped.
  - I ran a throwaway copy of the replace test against the first version of the `answer_values` insert trigger: the test failed, so it catches the hole. The second commit fixes that hole.
- **Migrations:** drift's scaffold. The schema of each version is kept in `drift_schemas/`, and `check.sh` generates the test helpers from it.
  - `migration_test.dart` upgrades from every kept version, triggers included.
  - It also creates a version 1 file holding a completed and an aborted run, checks its schema, reopens it, and finds the runs unchanged and still protected.
- **Saving:** each write is one transaction and updates the run's `last_changed_at`. A test writes, closes, reopens and finds the values.

### Decisions taken (to record)
1. **The schema is SQL in a `.drift` file.** Triggers, STRICT tables, CHECK constraints and partial indexes are written there, and the file is readable.
2. **No `drift_flutter`.** Our own opener uses `NativeDatabase.createInBackground` and sets SQLite's temporary folder itself. That gives one code path for the phone and the tests, and avoids the end-of-life `sqlite3_flutter_libs`.
3. **An answer is two tables:** `answers` holds the state and the timer, one row per step; `answer_values` holds one row per value and subject (a cell, a battery name, or neither). One step can hold several values.
4. **A value may hold both a number and a text.** What the run screen keeps while a number is half typed ("9.") is left to M5.
5. **Every child table of a run carries its own `run_id`,** tied to its parent by a composite foreign key. The triggers read the run's status in one lookup, and a row cannot point to an answer of another run.
6. **The insert and update triggers also refuse a replace of a closed row** through its id or the subject index. The protection then does not depend on the pragmas.
7. **A completed or aborted run must carry a hash** (CHECK constraint). `completeRun` and `abortRun` take it, and it is written in the one update that closes the run.
8. **At most one run in progress,** enforced by a unique partial index. This is storage.md section 3's proposal for "One checklist at a time".
9. **A unit's number of cells and its hardware options are checked against its model** by foreign keys; a cell's position is checked against its unit's number of cells by a trigger.
10. **Generated code is not committed.** `check.sh` regenerates it, and coverage leaves it out (default P18).
10b. **A new check in `tools/check.sh`, beyond regenerating:** it dumps the current schema and compares it with the kept file of its version, so a schema change without a new version fails. Please keep or remove it.
11. **`ManufactureDate` lives in `lib/data/db`,** stored as `YYYY-MM` or `YYYY-MM-DD` text. It can move to `lib/core/dates` later.
12. **Instants and durations are whole milliseconds,** instants in UTC.
13. **Tests outside `lib/data/db` import drift or sqlite3.** `migration_test.dart` imports `drift_dev` and the drift class (the verifier needs them), and the immutability and schema tests open the file with package:sqlite3, acting as an outside connection. Nothing under `lib/` outside `lib/data/db` imports drift or sqlite3, and a test enforces that.

### What I did not do
- No device run and no Android build.
- No repositories for screens, no seeding, no hash computation, no wiring of the database at start (I do not own `lib/startup`).
- `lib/data/format` and `lib/data/settings` are untouched.
- No `schema steps` file yet: with a single version there is no step to write. `database.md` says how to add it with version 2.

### Shared files and new worktrees
- **New worktrees:** a fresh worktree now needs the generated code before `flutter analyze`, `flutter test` or a device run. After `flutter pub get`, run:
  - `/home/arnaud/Local_Installs/flutter/bin/dart run build_runner build`
  - `mkdir -p test/data/db/generated && /home/arnaud/Local_Installs/flutter/bin/dart run drift_dev schema generate drift_schemas/app_database/ test/data/db/generated/`

  `tools/check.sh` does both itself. The agents' instructions only say `pub get`, so they should change.
- **Coverage exclusions:** I added a line to `tools/coverage-exclusions.txt`, whose header says only the main session changes it. Your brief allowed it for generated files.

### What the next wave needs
- **The hash:** compute it, pass it to `completeRun` and `abortRun`, and add the hash checks to `migration_test.dart`.
- **The device timing:** `integration_test/durable_saving_test.dart` on a device.
- **Opening the file at start:** call `openLocalDatabase` from the startup with a folder (for example the documents folder) and the cache folder as `temporaryDirectory`. Nothing opens it yet.
- **Starting a second run:** a second run in progress throws an untyped database error from the unique index. A repository should check `runInProgress()` first, or map that error.
- **Cells at the same position:** nothing yet stops two cells installed at one position at the same date. That is a repository rule.
- **Seeding:** the shipped definitions, models and cell-type levels (`addModel`, `addCellType`, `addDefinition` are ready), and the M11 rule that shipped levels come from the installed application.
- **Schema changes:** if version 1 must change before the closed test, it can still be edited and dumped again, as the second commit did. Once testers hold data, every change is a new version.

### Questions for Arnaud
None.