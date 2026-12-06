# Step 7: the local database

Milestone M2, first wave. The database of the application: one plain SQLite file, through drift, on the SQLite library that `package:sqlite3` ships with the application (plan, "Technical choices", rows Database, Saving, Immutability; [storage research](../step-5/research/storage.md), sections 1 to 3).

Written by the implementer of the wave on 2026-12-05. Nothing here is a domain value: no limit, level, duration or text that a diver reads is in the schema or in the code (gate 2). Every identifier that a checklist file gives (a model, a step, a value, a limit, a hardware option, a level, a source) is stored as opaque text.

## Where things are

| Path | What |
|---|---|
| `lib/data/db/schema.drift` | The schema: tables, indexes, the view, the triggers. The one place to read it. |
| `lib/data/db/local_database.dart` | `LocalDatabase`, the interface the rest of the code uses, with its plain types. It imports no database package. |
| `lib/data/db/drift_local_database.dart` | Its implementation on drift. |
| `lib/data/db/open_local_database.dart` | `openLocalDatabase(file)`: opens the file in a background isolate, with the settings of every connection (`configureConnection`). |
| `lib/data/db/manufacture_date.dart` | The manufacture date of a cell: a month, with or without a day. |
| `lib/data/db/app_database.dart` | The drift class and the schema version. |
| `build.yaml` | The options of the code generator (SQLite 3.54, JSON functions, where the kept schemas go). |
| `drift_schemas/app_database/drift_schema_vN.json` | The schema of each version, kept in the repository. |
| Not committed | `lib/data/db/app_database.g.dart` and `test/data/db/generated/`: `tools/check.sh` generates them, before the analysis and the tests. |

Only `lib/data/db` imports drift or sqlite3; `test/data/db/schema_test.dart` fails otherwise. The tests open real files of this machine, in a temporary folder, with no device.

## The file and its connection

- The file is `universal_ccr_checklist.sqlite` (`databaseFileName`) in a folder that the caller gives. Which folder, and where the application opens it at start, is the next wave (the startup is not this task's file).
- Every connection runs, before anything else: `journal_mode = WAL` and `synchronous = FULL`, the durable mode of storage.md section 2 ("WAL mode with `synchronous=FULL`"); `foreign_keys = ON`, which SQLite leaves off on each connection; `recursive_triggers = ON`, so that a row replaced by `INSERT OR REPLACE` fires the triggers (storage.md section 3). `LocalDatabase.connectionSettings()` reads them back; a test checks them after a reopen.
- On Android the caller gives `temporaryDirectory` (the cache folder of the application), because SQLite cannot reach its default temporary folder there (drift_flutter does the same).
- Every table is `STRICT`. No column is `REAL`: a number is a scaled integer `*_unscaled` with its `*_scale`, read back as an `ExactDecimal` with its scale (1.50 stays 1.50). Dates are `YYYY-MM-DD` texts, a time of day `HH:MM`, an instant a whole number of milliseconds since 1970-01-01 UTC, a duration a whole number of milliseconds.

## Tables

| Table | Columns | Entity of the plan ("Data model") | Requirement |
|---|---|---|---|
| `models` | `id`, `model_key` (unique), `name`, `origin` (shipped, created, imported) | Model | MOD-01a |
| `model_cell_counts` | `model_id`, `cell_count` | Model: "the numbers of cells it allows" | CELL-04, CELL-05a (M4 uses it) |
| `model_hardware_options` | `model_id`, `option_key` | Model: "hardware options" | FIELD-08 |
| `units` | `id`, `model_id`, `name`, `cell_count` (one that its model allows: foreign key to `model_cell_counts`) | Unit | MOD-02a |
| `unit_hardware_options` | `unit_id`, `model_id`, `option_key` (an option of the unit's own model: foreign keys) | Unit: "its hardware options" | FIELD-08 |
| `cell_types` | `id`, `type_key` (unique), `technology` (galvanic, solid_state) | Cell type | CELL-07a |
| `cell_type_levels` | `id`, `cell_type_id`, `level_key`, `factor`, `side` (low, high), `level` (info, warning, critical), `value_unscaled`, `value_scale`, `unit`, `number_raises_level`, `edited` | Cell type: "Each level remembers whether it is the shipped value or was edited by the user" | CELL-07a, CELL-07c (M3 gives the levels) |
| `cells` | `id`, `unit_id`, `cell_type_id`, `position` (from 1, at most the unit's number of cells: trigger), `manufacture_date` (`YYYY-MM` or `YYYY-MM-DD`, may be empty), `installation_date` (may be empty), `removal_date` (not before the installation) | Cell | MOD-02b, CELL-01 |
| `checklist_definitions` | `id`, `model_id`, `definition_key`, `version`, `kind` (checklist, reminder), `origin`, `altered`, `copied_from_id`, `body_json` (the JSON text of the checklist file format, not read here) | Checklist definition | MOD-01b, MOD-03 |
| `runs` | `id`, `unit_id`, `definition_id`, `status` (in_progress, completed, aborted), `abort_reason` (only when aborted), `run_date`, `run_time` (may be empty), `diver_name`, `origin` (app, typed, scanned), `notes`, `location`, `buddy`, `definition_json` (the frozen copy), `cell_types_json` (the frozen levels, may be empty), `altered`, `content_hash` (required once completed or aborted), `started_at`, `last_changed_at` | Run | MOD-02b, CHK-14, CHK-37 |
| `answers` | `id`, `run_id`, `step_key`, `state` (not_answered, passed, failed, skipped), `timer_started_at`, `held_ms`; one per step of a run | Answer | FIELD-01 |
| `answer_values` | `id`, `run_id`, `answer_id`, `value_key`, `cell_id` or `battery_name` (or neither), `number_unscaled`, `number_scale`, `text_value`; one per value, subject and answer | Answer: "a value, the cell or battery it is about" | FIELD-02, CELL-21 |
| `recorded_warnings` | `id`, `run_id`, `answer_id`, `answer_value_id` (both may be empty), `level`, `cause`, `limit_key`, `limit_side`, `limit_unscaled`, `limit_scale`, `limit_unit`, `limit_number_raises_level`, `limit_source`, `limit_edited_by_user` | Recorded warning | FIELD-04 (M3 records them) |
| view `battery_values` | `unit_id`, `battery_name`, `run_id`, `status`, `run_date`, `run_time`, `step_key`, `value_key`, `number_unscaled`, `number_scale` | Battery: "a name on the unit, and the series of values recorded for it" | CELL-21 |

Indexes: `runs_one_in_progress`, a unique index on the status of the runs in progress, so that the database holds at most one ("One checklist at a time"); `answer_values_one_per_subject`, one value per answer, value and subject.

Foreign keys: nothing that a run points to (its unit, its definition, a cell of a value) can be deleted while the run exists; no `ON DELETE CASCADE` or `SET NULL` reaches a run table from outside. Deleting a run in progress (a cancel) deletes its answers, values and warnings with it.

## Immutability

REQUIREMENTS.md: "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least)." (CHK-14) and "An aborted checklist is kept in the history and is immutable like a completed one." (CHK-37).

The run tables are `runs` and every table with a foreign key to one of them: today `answers`, `answer_values`, `recorded_warnings`. Each child table carries its own `run_id`, tied to its parent by a composite foreign key, so that every trigger reads the status of the run directly. For each of them, `schema.drift` has three triggers, `BEFORE INSERT`, `BEFORE UPDATE` and `BEFORE DELETE`, that raise `closed run is immutable: <table>` when:

- the row belongs to a completed or aborted run (for an update: before or after the change);
- an insert, or an update of the key, would replace a row of a completed or aborted run (`INSERT OR REPLACE`, `REPLACE`, `UPDATE OR REPLACE`), through its `id` or, for `answer_values`, through the unique subject of a value (the answer it points to belongs to a closed run). The tests show this holding on a connection where `recursive_triggers` and `foreign_keys` are both off; the application's own connection has both on.

For `runs`, the update trigger keys on the old status: the one update from in progress to completed or aborted passes, and the hash must be written in that same update (`completeRun` and `abortRun` take it; a `CHECK` refuses a closed run without one). The Dart layer turns the error into a `ClosedRunException`.

**There is no bypass.** REQUIREMENTS.md gives one exception: "An import replaces everything, completed checklists included: it is the one accepted exception to "neither modified nor deleted"." The plan settles how ("Upgrades", "How an import replaces everything"): "The whole database file is replaced, after it was checked; no row of a completed or aborted run is ever deleted by a statement, so the triggers need no bypass". So this layer has no flag, table, pragma or method that turns the triggers off, and no method that takes SQL. `test/data/immutability_test.dart` checks the sources of `lib/data/db` for statements that would (`DROP TRIGGER`, a pragma set off, raw execution outside the setup of the connection) and lists the methods of the interface, so that a new one is read in review. The import itself is milestone M11.

What the triggers do not stop, as storage.md section 3 says: someone who edits the file with another tool, who can drop the triggers. A migration may also drop and recreate them (below).

Tests: `test/data/immutability_test.dart` finds the run tables from the foreign keys of the file, fails for a table without its three triggers, then tries every kind of change on every row of a completed and of an aborted run, from a second connection, with recursive triggers off and on, and through every write of the layer, also after the file was closed and reopened; and checks that a run in progress can still be changed, completed, aborted and cancelled.

## Saving

One transaction per field change: each write method of `LocalDatabase` (`saveStepState`, `saveStepTimer`, `saveValue`, `saveRunText`, `saveRunDateTime`, `recordWarning`) is one transaction, which also writes `last_changed_at` of the run (default P29 counts the 6 hours from it). A test writes, closes the file, reopens it and finds the values. A number that cannot be stored is refused before anything is written. The timing of a durable write on a phone is the next wave (`integration_test/durable_saving_test.dart`, gate of M2).

## Adding a schema version

drift's own scaffold ([drift migrations](https://drift.simonbinder.eu/migrations/)):

1. Change `schema.drift`, and raise `schemaVersion` in `app_database.dart`.
2. Keep the new schema: `dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/app_database/`, and commit the new `drift_schema_vN.json`. Never edit a kept file. `tools/check.sh` fails while the current schema differs from the kept file of its version.
3. Generate the step helpers, `dart run drift_dev schema steps drift_schemas/app_database/ lib/data/db/schema_versions.g.dart`, add that command to the database step of `tools/check.sh`, and write the step from N-1 to N in a `migration` getter of `AppDriftDatabase` (`stepByStep`). A step that rebuilds a run table drops its triggers first and recreates them at its end: a migration is the one place where that is allowed (storage.md section 3, point 4), and it must be written in the migration file, which the source check of the immutability test then has to name.
4. `test/data/migration_test.dart` upgrades from every kept version (the list comes from `drift_schemas/`). Add a case that fills a database of version N-1 with a completed and an aborted run (`verifier.schemaAt(N - 1)` and its raw database), migrates it, and checks that every row and every hash is unchanged and that the triggers refuse a change again.

## Decisions taken

| # | Decision | Why |
|---|---|---|
| 1 | The schema is written in SQL, in a `.drift` file, not in Dart table classes. | Triggers, `STRICT`, `CHECK` and partial indexes live there, and the file is readable by anyone who opens the database. |
| 2 | No `drift_flutter`: our own opener on `NativeDatabase.createInBackground`, which sets the temporary folder of SQLite itself. | One code path for the phone and the tests; the opener takes its file from the caller, so it needs no plugin. `drift_flutter` would also pull in `sqlite3_flutter_libs`, an empty package at end of life (storage.md section 1). |
| 3 | An answer is split in two tables: `answers` (one per step: the state and the timer) and `answer_values` (one per value and subject). | A step can hold several values: one per cell, a choice and a number, a typed text. |
| 4 | A value may hold a number and a text at the same time. | What the run screen keeps while a number is being typed (for example "9.") is decided in M5; the column is there. |
| 5 | Each child table of a run carries `run_id`, tied to its parent by a composite foreign key. | Every trigger reads the status of its run in one lookup, and a row cannot point to an answer of another run. |
| 6 | The insert triggers also refuse to replace an existing row of a closed run, beside `recursive_triggers = ON`. | The protection then holds on any connection, also one that did not set the pragma. |
| 7 | A completed or aborted run must have a hash: `completeRun` and `abortRun` take it. | The hash is written in the one update that closes the run, which the triggers allow. How it is computed is the next wave. |
| 8 | At most one run in progress, by a unique partial index. | "One checklist at a time"; storage.md section 3 proposes it. |
| 9 | A unit's number of cells, and its hardware options, are checked against its model by foreign keys; a cell's position by a trigger. | Safe side: a unit cannot hold a number of cells its model does not allow. |
| 10 | Generated code is not committed; `tools/check.sh` regenerates it; the coverage leaves out `lib/data/db/*.g.dart`. | The plan, "How step 7 is run"; default P18. |
| 10b | The database step of `tools/check.sh` also dumps the current schema and compares it with the kept file of its version. | A change of the schema without a new version would otherwise pass, and the migration test would test nothing. It is a check beyond regenerating: the main session may keep or remove it. |
| 11 | The manufacture date is stored as text `YYYY-MM` or `YYYY-MM-DD`; `ManufactureDate` lives in `lib/data/db`. | REQUIREMENTS.md: "the manufacture date is just a year and a month, with no day". It may move to `lib/core/dates` when another part needs it. |
| 12 | Instants and durations are whole milliseconds, in UTC. | No floating point column; enough for a timer. |
