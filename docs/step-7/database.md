# Step 7: the local database

Milestone M2, first and second waves. The database of the application: one plain SQLite file, through drift, on the SQLite library that `package:sqlite3` ships with the application (plan, "Technical choices", rows Database, Saving, Immutability; [storage research](../step-5/research/storage.md), sections 1 to 3).

Written by the implementer of the first wave on 2026-12-05, corrected after the two reviews of `docs/step-7/reviews/m2-wave-1/`; the second wave (same day) added what a closed run freezes, the protection of what a run points to on any connection, and the hash of a closed run. Nothing here is a domain value: no limit, level, duration or text that a diver reads is in the schema or in the code (gate 2). Every identifier that a checklist file gives (a model, a step, a value, a limit, a hardware option, a level, a source) is stored as opaque text.

## Where things are

| Path | What |
|---|---|
| `lib/data/db/schema.drift` | The schema: tables, indexes, the view, the triggers. The one place to read it. |
| `lib/data/db/local_database.dart` | `LocalDatabase`, the interface the rest of the code uses, with its plain types and its exceptions. It imports no database package. |
| `lib/data/db/drift_local_database.dart` | Its implementation on drift, and the mapping of the errors of SQLite to the exceptions of the interface. |
| `lib/data/db/open_local_database.dart` | `openLocalDatabase(file)`: opens the file in a background isolate, with the settings of every connection (`configureConnection`). |
| `lib/data/db/schema_upgrade.dart` | The one place where a migration turns the foreign keys off, rebuilds a table and recreates the triggers and views ("Adding a schema version"). Nothing calls it while version 1 is the last. |
| `lib/data/db/run_hash.dart` | The canonical form of a closed run, version 1, and its SHA-256 ("The hash of a closed run"). |
| `lib/data/db/manufacture_date.dart` | The manufacture date of a cell: a month, with or without a day. |
| `lib/data/db/app_database.dart` | The drift class and the schema version. |
| `build.yaml` | The options of the code generator (SQLite 3.54, JSON functions, where the kept schemas and the test helpers go). |
| `drift_schemas/app_database/drift_schema_vN.json` | The schema of each version, kept in the repository. |
| `test/data/db/kept/closed_runs_vN.sqlite` | A database file of each version, written by the layer of that version, with a completed, an aborted and an open run whose hashes that code stored ("Adding a schema version", point 5). Written once, on request, by `test/data/db/kept/kept_file_test.dart`. |
| Not committed | `lib/data/db/app_database.g.dart` and `test/data/db/generated/`: `tools/check.sh` generates them, before the analysis and the tests. |

Only `lib/data/db` imports drift or sqlite3 (`test/data/db/schema_test.dart` fails otherwise), and outside `lib/data/db` only `local_database.dart`, `open_local_database.dart` and `manufacture_date.dart` may be imported (`test/data/immutability_test.dart` fails otherwise). The tests open real files of this machine, in a temporary folder, with no device.

## The file and its connection

- The file is `universal_ccr_checklist.sqlite` (`databaseFileName`) in a folder that the caller gives. Which folder, and where the application opens it at start, is the next wave (the startup is not this task's file).
- Every connection runs, before anything else: `journal_mode = WAL` and `synchronous = FULL`, the durable mode of storage.md section 2 ("WAL mode with `synchronous=FULL`"); `foreign_keys = ON`, which SQLite leaves off on each connection; `recursive_triggers = ON`, so that a row replaced by `INSERT OR REPLACE` fires the triggers (storage.md section 3). `configureConnection` reads each of them back and throws when one did not take: SQLite answers a refused WAL with the mode it kept, not with an error. A file that cannot be opened in that mode fails at `openLocalDatabase`.
- `temporaryDirectory`, when given, sets `sqlite3.tempDirectory`: one global of the native library for the whole process (the last opener wins), where SQLite writes a temporary file when it needs one. The library that ships is built with `TEMP_STORE=2` (a test reads it in `PRAGMA compile_options`), so its temporary tables stay in memory unless a connection asks for files. On Android the caller gives the cache folder of the application, as drift_flutter does.
- Every table is `STRICT`. No column is `REAL`: a number is a scaled integer `*_unscaled` with its `*_scale`, read back as an `ExactDecimal` with its scale (1.50 stays 1.50). Dates are `YYYY-MM-DD` texts, a time of day `HH:MM`, an instant a whole number of milliseconds since 1970-01-01 UTC, a duration a whole number of milliseconds. A `CHECK` refuses a date or a time that does not exist (a 13th month, a 31st of February, a year 0, 24:00): `date()` and `time()` of SQLite give another text for it.

## Tables

| Table | Columns | Entity of the plan ("Data model") | Requirement |
|---|---|---|---|
| `models` | `id`, `model_key` (unique), `name`, `origin` (shipped, created, imported) | Model | MOD-01a |
| `model_cell_counts` | `model_id`, `cell_count` | Model: "the numbers of cells it allows" | CELL-04, CELL-05a (M4 uses it) |
| `model_hardware_options` | `model_id`, `option_key` | Model: "hardware options" | FIELD-08 |
| `units` | `id`, `model_id`, `name`, `cell_count` (one that its model allows: foreign key to `model_cell_counts`; never below a position that one of its cells holds: trigger) | Unit | MOD-02a |
| `unit_hardware_options` | `unit_id`, `model_id`, `option_key` (an option of the unit's own model: foreign keys) | Unit: "its hardware options" | FIELD-08 |
| `cell_types` | `id`, `type_key` (unique), `technology` (galvanic, solidState) | Cell type | CELL-07a |
| `cell_type_levels` | `id`, `cell_type_id`, `level_key`, `factor`, `side` (low, high), `level` (info, warning, critical), `value_unscaled`, `value_scale`, `unit`, `number_raises_level`, `edited` | Cell type: "Each level remembers whether it is the shipped value or was edited by the user" | CELL-07a, CELL-07c (M3 gives the levels) |
| `cells` | `id`, `unit_id`, `cell_type_id`, `position` (from 1, at most the unit's number of cells: trigger), `manufacture_date` (`YYYY-MM` or `YYYY-MM-DD`, may be empty), `installation_date` (may be empty), `removal_date` (not before the installation) | Cell | MOD-02b, CELL-01 |
| `checklist_definitions` | `id`, `model_id`, `definition_key`, `version`, `kind` (checklist, reminder), `origin`, `altered`, `copied_from_id`, `body_json` (the JSON text of the checklist file format, not read here) | Checklist definition | MOD-01b, MOD-03 |
| `runs` | `id`, `unit_id`, `definition_id` (a checklist, never a reminder, of the model of its unit: trigger), `status` (in_progress, completed, aborted), `abort_reason` (only when aborted), `run_date`, `run_time` (may be empty), `diver_name`, `origin` (app, typed, scanned), `notes`, `location`, `buddy`, `definition_json` (the frozen copy of the body of its definition: trigger), `cell_types_json` (the frozen levels, taken when the run starts: never null, an empty JSON array when the checklist has no cell level), `altered` and `definition_origin` (copied from the definition: trigger), `unit_cell_count` and `unit_hardware_options_json` (copied from the unit: trigger), `content_hash` and `content_hash_form` (present exactly when completed or aborted), `started_at`, `last_changed_at` | Run | MOD-02b, CHK-14, CHK-37, FIELD-08 |
| `answers` | `id`, `run_id`, `step_key`, `state` (not_answered, passed, failed, skipped), `timer_started_at`, `held_ms`; one per step of a run | Answer | FIELD-01 |
| `answer_values` | `id`, `run_id`, `answer_id`, `value_key`, `cell_id` (a cell of the unit of the run: trigger, at insert and update of the value) with `cell_position` (within the number of cells that the run froze: trigger), `cell_type_key`, `cell_technology` (copied from the cell when the value is written: trigger), or `battery_name` (or neither), `number_unscaled`, `number_scale`, `text_value`; one per value, subject and answer | Answer: "a value, the cell or battery it is about" | FIELD-02, CELL-21, MOD-02b |
| `recorded_warnings` | `id`, `run_id`, `answer_id`, `answer_value_id` (both may be empty), `level`, `cause`, `limit_key`, `limit_side`, `limit_unscaled`, `limit_scale`, `limit_unit`, `limit_number_raises_level`, `limit_source`, `limit_edited_by_user` | Recorded warning | FIELD-04 (M3 records them) |
| view `battery_values` | `unit_id`, `battery_name`, `run_id`, `status`, `run_date`, `run_time`, `step_key`, `value_key`, `number_unscaled`, `number_scale` | Battery: "a name on the unit, and the series of values recorded for it" | CELL-21 |

The view `battery_values` reads completed and aborted runs only. A run in progress can still be cancelled, and REQUIREMENTS.md says "a cancelled checklist is not recorded, and so it is not in the statistics"; for an aborted one it says "Its values count in the statistics".

Indexes: `runs_one_in_progress`, a unique index on the status of the runs in progress, so that the database holds at most one ("One checklist at a time"); `answer_values_one_per_subject`, one value per answer, value and subject. And five for the lookups of the triggers, which would otherwise read every run or value of the history at each write of a cell, a unit or a definition, and at each start of a run (review of the frozen copies, R5): `runs_of_a_unit` (`runs.unit_id`), `runs_of_a_definition` (`runs.definition_id`), `answer_values_of_a_cell` (`answer_values.cell_id`), `answer_values_of_a_run` and `recorded_warnings_of_a_run` (`run_id`; `answers` has one already, the first column of its unique `(run_id, step_key)`).

Foreign keys: no foreign key deletes in cascade, or sets to null, towards a run table, nor between two run tables. So `DROP TABLE runs` (or `answers`, `answer_values`) fails loudly on a connection with foreign keys on, instead of deleting the rows of the closed runs that point to it; a test shows it. Cancelling a run in progress ("a cancelled checklist is not recorded") is the one legitimate deletion of a run: `cancelRun` deletes its warnings, values, answers and the run itself, in that order, in one transaction. What a run points to (its unit, its definition, the cell of a value, the model of its unit) is protected by triggers too, on any connection, also one that left `foreign_keys` off as a plain SQLite tool does ("What a run points to" below).

Other rules of the schema, each a trigger with its own message: a cell sits at a position its unit has; a unit's number of cells does not go below a position that one of its cells holds, also when the unit is written again by `REPLACE INTO units`; a run is of a checklist of the model of its unit, never of a reminder (plan, "Data model": "A reminder is text only: it is never run"); a run carries the altered mark of its definition (REQUIREMENTS.md: "its records are marked as modified from the original"), and `startRun` copies it, never from the caller; a run carries the copies of "What a closed run freezes" below; a run in progress keeps its key, its unit, its definition, that mark and those copies; a new run never takes the key of a run in progress (`REPLACE INTO runs`) nor rows left under its key by a run deleted behind the triggers; a value is about a cell of the unit of its run (MOD-02b), at its insert and at each update of its cell, at a position within the number of cells that its run froze. A unit, a definition or a cell that does not exist is left to the foreign keys.

## One vocabulary with the file format

Where the database stores a word that comes from a checklist file or from the cell types file, it stores the word of the file format (`lib/data/format`, the other task of this wave), exactly:

| What | Words | Column, and whether a `CHECK` holds the list |
|---|---|---|
| The level of a limit or of a warning | `info`, `warning`, `critical` | `cell_type_levels.level`, `recorded_warnings.level` (CHECK) |
| The side of a limit | `low`, `high` | `cell_type_levels.side`, `recorded_warnings.limit_side` (CHECK) |
| The kind of a list | `checklist`, `reminder` | `checklist_definitions.kind` (CHECK) |
| The origin of a checklist (and of a model) | `shipped`, `created`, `imported` | `checklist_definitions.origin`, `models.origin`, `runs.definition_origin` (CHECK) |
| The kind of a cell | `galvanic`, `solidState` | `cell_types.technology`, `answer_values.cell_technology` (CHECK) |
| The kind of the source of a limit | `printed`, `manual`, `requirements`, `arnaud`, `proposed`, `user` | `recorded_warnings.limit_source` (free text) |
| The unit of a number | `mV`, `V`, `bar`, `%`, `s`, `min`, `h`, `months`, `years` | `cell_type_levels.unit`, `recorded_warnings.limit_unit` (free text) |

The kinds of source and the units stay free text in the schema: the file format of version 1 is not frozen, and a new word there would otherwise be a new schema version that rebuilds `recorded_warnings`, a run table. Which words are accepted is then the business of the code that reads a file (the decoder of the format), not of this schema. A test that pins the two vocabularies together is written by the main session after the merge.

The words that are only the database's own stay as they are: the status of a run (`in_progress`, `completed`, `aborted`), the state of an answer (`not_answered`, `passed`, `failed`, `skipped`), the origin of a run (`app`, `typed`, `scanned`).

## Immutability

REQUIREMENTS.md: "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least)." (CHK-14) and "An aborted checklist is kept in the history and is immutable like a completed one." (CHK-37).

The run tables are `runs`, every table with a foreign key to one of them, and every table with a column `run_id`, `answer_id` or `answer_value_id`: today `answers`, `answer_values`, `recorded_warnings`. Each such column must be a foreign key. Each child table carries its own `run_id`, tied to its parent by a composite foreign key, so that every trigger reads the status of the run directly. For each run table, `schema.drift` has three triggers, `BEFORE INSERT`, `BEFORE UPDATE` and `BEFORE DELETE`, for every row and every column, that raise `closed run is immutable: <table>`. The first condition of each `WHEN` is that the row belongs to a completed or aborted run (for an update: before or after the change); the others are joined to it by `OR` only, and refuse:

- an insert, or an update of the key, that would replace a row of a completed or aborted run (`INSERT OR REPLACE`, `REPLACE`, `UPDATE OR REPLACE`), through its `id` or, for `answer_values`, through the unique subject of a value (the answer it points to belongs to a closed run);
- a warning that points to an answer or a value of a closed run;
- a run inserted as completed or aborted: a run starts in progress, and only an update closes it.

These hold on any connection, also one where `recursive_triggers` and `foreign_keys` are both off; the tests show it. The application's own connection has both on.

For `runs`, the update trigger keys on the old status: the one update from in progress to completed or aborted passes, and the hash and the frozen copy of the cell-type levels must be there when it does (`completeRun` and `abortRun` compute the hash in the transaction that closes the run, and a `CHECK` refuses a closed run without one and a run in progress with one; the copy of the levels is `NOT NULL` on every run, taken by `startRun`).

**There is no bypass.** REQUIREMENTS.md gives one exception: "An import replaces everything, completed checklists included: it is the one accepted exception to "neither modified nor deleted"." The plan settles how ("Upgrades", "How an import replaces everything"): "The whole database file is replaced, after it was checked; no row of a completed or aborted run is ever deleted by a statement, so the triggers need no bypass". So this layer has no flag, table, pragma or method that turns the triggers off, and no method that takes SQL. `test/data/immutability_test.dart` reads every statement of `lib/data/db` that runs outside drift's query builder, whatever its quotes (`execute`, `customStatement`, `customSelect`, `customUpdate`, `customInsert`, a raw `select`...), and every protection it could turn off (`DROP TRIGGER`, a pragma set off, a table dropped or rebuilt...), and fails on any that is not in its pinned list. The pinned list has the setup of each connection and its read-back, the reading of the settings, and one exemption: `lib/data/db/schema_upgrade.dart`, the migration file, with its four statements. The test also lists the methods of the interface, so that a new one is read in review. The import itself is milestone M11.

What the triggers do not stop, as storage.md section 3 says: someone who edits the file with another tool, who can drop the triggers. A migration also drops and recreates them (below).

Tests: `test/data/immutability_test.dart` finds the run tables from the schema, fails for a table without its three triggers or with a trigger whose `WHEN` another condition can switch off, then tries every kind of change on every row of a completed and of an aborted run, from a second connection, with recursive triggers off and on, and through every write of the layer, also after the file was closed and reopened; and checks that a run in progress can still be changed, completed, aborted and cancelled.

## What a closed run freezes

The plan, "Technical choices", Immutability: "each run stores a hash of its content and a frozen copy of the checklist and limits it was run with", because "A later edit of a checklist or of a cell-type level must not change what a past record shows." A past record must not depend on a row that can still change, so the run keeps its own copy of everything it shows that lives in such a row. The copy of the cell-type levels is given by the caller when the run starts (`NewRun.cellTypesJson`), since this layer does not read the levels into the form a run is judged with; no trigger holds it to its rows, and while the run is in progress no trigger refuses a change of it (what an edit of a level does to a run in progress is left to M4 and M5 by decision D23). Every other copy is taken by the layer from the row itself, never from the caller, and a trigger refuses a run whose copies differ from their rows when it starts. The copy of the checklist is the body of the definition, byte for byte: default P26 of the plan, "a run in progress finishes on the version it started with". The copies of the run never change while it is in progress (trigger `runs_keep_their_unit_and_definition`). The copy of a cell in a value is checked against the cell when the value is inserted, and when its cell or one of these copied columns is updated; `saveValue` writes them again with each value, so the copy is the cell as it was at the last write of that value, which only a run in progress allows. An update of the number or the text alone, by another tool, keeps the copy it holds (review of the frozen copies, R4). A value about a cell is at a position within the number of cells that its run froze (trigger `answer_values_cell_within_its_run_on_insert` and `..._on_update`). Once the run is closed, every copy is held by the triggers of immutability and by the hash.

**Open, for milestone M4:** which rule holds the copies of the cells of one run together. Today two values of one run can hold copies that disagree with each other (the cell was corrected between them: two values at position 1 and none at position 2, or the type before and after a correction): either the copy is taken at the first write of a value only, or the closing takes every copy of the run again. This layer does not decide it (review of the frozen copies, S2).

| What | Where | When it is taken | Held by |
|---|---|---|---|
| The checklist it is run with | `runs.definition_json` | start, copied by `startRun` from `checklist_definitions.body_json`, byte for byte | trigger `runs_start_with_the_copies_of_their_definition_and_unit`; then `runs_keep_their_unit_and_definition` |
| The cell-type levels it is judged with | `runs.cell_types_json` | start of the run (`NewRun.cellTypesJson`, decision D23) | the caller gives it; no trigger, and open while the run is in progress (D23) |
| Whether the user altered a shipped checklist to make it | `runs.altered` | start, copied by `startRun` | trigger `runs_start_with_the_altered_mark` |
| Where its checklist comes from: `shipped`, `created`, `imported` | `runs.definition_origin` | start, copied by `startRun` | trigger `runs_start_with_the_copies_of_their_definition_and_unit` |
| The number of cells of its unit: the millivolt blanks of the run | `runs.unit_cell_count` | start, copied by `startRun` | same trigger |
| The hardware options of its unit: the steps that depend on hardware | `runs.unit_hardware_options_json`, a JSON array of the option keys, sorted by their bytes, each once | start, copied by `startRun` | same trigger: the same set of keys, each a text |
| The position of the cell a value is about, and the key and kind of its type | `answer_values.cell_position`, `cell_type_key`, `cell_technology` | each time the value is written (`saveValue`) | triggers `answer_values_copy_of_its_cell_on_insert` and `..._on_update`; the position within the run's `unit_cell_count`: `answer_values_cell_within_its_run_on_insert` and `..._on_update` |

Not frozen, by decision (table "Decisions taken", 17): the name of the unit, and the dates of a cell. Both are corrections a diver must be able to make in milestone M4 (REQUIREMENTS.md: "the user need to be able to input an approximate date for the last change date"); a corrected date is the truth about the cell, so a past record shows it as corrected. What judged the run at that time is in its recorded warnings, which keep the limit applied and where it came from.

**How a recorded warning says that its limit came from a created or an imported checklist.** A warning holds its `run_id`; its run holds `definition_origin` and `altered`, the origin and the altered mark of the checklist it was run with, frozen when it started. For a limit of the checklist, that origin is the origin of the limit; `limit_source` is the kind of source the checklist file gave for it, and `limit_edited_by_user` says whether the user had edited it. With any SQLite tool:

```sql
SELECT w.*, r.definition_origin, r.altered
FROM recorded_warnings w JOIN runs r ON r.id = w.run_id;
```

Through the interface: `warningsOf(runId)` gives the warnings, `run(runId)` the `RunRow`, whose `definitionOrigin` and `altered` are those copies.

## What a run points to

A run points to its unit and to its definition, a value to its cell, and the unit to its model. The foreign keys protect them only on a connection that set `foreign_keys = ON` (schema review M2): the triggers below hold on any connection, whatever `foreign_keys` and `recursive_triggers` are. Each refuses with a message that starts with `row that a run points to` (`ConstraintKind.rule` in the layer), for a run in progress as for a closed one:

| Table | Refused when a run (for a cell: a value) points to the row |
|---|---|
| `units` | a delete; a new key (`id`, also through `rowid`); a row written again under its key (`REPLACE`, `INSERT OR REPLACE`, `UPDATE OR REPLACE` onto it); another `model_id` |
| `checklist_definitions` | a delete; a new key; a row written again under its key or under its unique `(origin, definition_key, version)`; another `kind` (it would become a reminder) or `model_id` |
| `cells` | a delete; a new key; a row written again under its key; another `unit_id` (REQUIREMENTS.md: "A cell does not change position and does not move to another unit, not in the first version") |
| `models` (pointed to by the unit of a run) | a delete; a new key; a row written again under its key or its unique `model_key` |

An insert comes before its conflict is resolved, so an upsert (`INSERT ... ON CONFLICT DO UPDATE`) of such a row is refused too, and adding a model or a definition under the key of one that a run points to is refused by the rule (`ConstraintKind.rule`) before the unique key: code that writes such a row again writes it by an `UPDATE`, which these triggers leave open but for the columns above (the name of a model and the body of a definition, which the start of the application writes again over its shipped rows, stay open).

Left open on purpose: what a diver must be able to correct in milestone M4 (the name of a unit, the dates of a cell, its type typed wrong), and the position of a cell, which M4 decides; the run's own copies keep the record right whatever M4 decides. A unit's number of cells and hardware options, and a definition's body, origin and altered mark, may change too: the run has its copies (a definition is meant never to be updated in place, schema review R4, milestone M8). `cell_types` and `cell_type_levels` are left to the foreign keys: no run row points to them, the run freezes the levels and each value the key and kind of its type (decision 18). A unit, a cell or a definition that no run points to can still be deleted or changed.

**The key of a run.** A run in progress cannot be given another key (`UPDATE runs SET id` or `rowid`: trigger `runs_keep_their_unit_and_definition`, which fires on every update, with no list of columns, since `UPDATE OF id` does not fire on `SET rowid`). No run is inserted under the key of a run in progress (`runs_take_no_key_of_another`, `BEFORE INSERT`: `REPLACE INTO runs` would delete it and insert it again, on another unit, over its answers and values, checked only against its new unit), nor under a key that a row of `answers`, `answer_values` or `recorded_warnings` already carries (`runs_take_no_rows_of_another`, `AFTER INSERT`: SQLite gives a key it chooses only after the `BEFORE` triggers, where it is -1). A completed or aborted run is refused by the triggers of immutability. Both messages start with `run under the key of another run or of its rows` (`ConstraintKind.rule`). If a tool deletes a run in progress behind the triggers and leaves its rows, `startRun` is then refused, since SQLite gives the new run the key of the one deleted: the file must be repaired, a new run never takes the rows over (review of the frozen copies, M1).

**What the seeding of the shipped rows (part b of this wave) may and may not do** with a row that a run points to (review of the frozen copies, S3):

- It writes such a row again by `UPDATE` only. `REPLACE`, `INSERT OR REPLACE`, an upsert (`INSERT ... ON CONFLICT DO UPDATE`) and `INSERT OR IGNORE` are all refused by the `BEFORE INSERT` triggers above, which fire before the conflict is resolved: `INSERT OR IGNORE` does not skip the row quietly, it fails.
- It never writes `cell_types` by `REPLACE INTO cell_types`: with foreign keys on, the delete of the old row deletes in cascade every level of that type, the levels the user edited included (the plan, "Upgrades": "The user's edits of levels are kept, as edits"). It updates the type and its levels.
- A new version of the application cannot drop a number of cells or a hardware option of a model that a unit uses: the foreign keys of `units` and `unit_hardware_options` refuse it. Such a change is a migration, not a seeding.
- These columns stay open to `UPDATE` on a row that a run points to, in the four modes of a connection (`test/data/db/what_a_run_points_to_test.dart`): `models.name`, `model_key` (unless another model that a run points to has that key), `origin`; `checklist_definitions.body_json`, `version`, `origin`, `altered`, `copied_from_id` (not to the `(origin, definition_key, version)` of another definition that a run points to), but not `kind` nor `model_id`; `cell_types.type_key`, `technology`; every column of `cell_type_levels`; adding or deleting a number of cells or an option of a model that no unit uses. And what a diver corrects in M4: `units.name`, `cell_count` (not below a position one of its cells holds), its options; `cells.manufacture_date`, `installation_date`, `removal_date`, `cell_type_id`, `position`. A run in progress keeps its own copies whatever changes there.

`REPLACE INTO units` with fewer cells than one of its cells holds is refused by `units_cell_count_holds_its_cells_on_insert`, and `UPDATE OR REPLACE units SET id = ...` that gives a unit of fewer cells the key of such a unit by `units_cell_count_holds_its_cells`, which fires on any update; whether a run points to the unit or not (review of the corrections, L4).

## The hash of a closed run

`completeRun` and `abortRun` compute it, in the transaction that closes the run, from the content of the run as that one update leaves it (its new status, the reason of an abort, the instant of closing), and write it with the run's new status: no caller gives a hash, so none can give a wrong one. The reason of an abort cannot be stored before that update (a `CHECK` keeps it for an aborted run, and a second update of a closed run is refused), so after the update the run is read back from the database, in the same transaction, and hashed again: if what the database holds is not what was hashed, a `StateError` rolls the closing back and the run stays in progress. A run closed by the layer always matches its own hash (review of the hash, M1).

**Texts are stored as given, or refused.** SQLite stores UTF-8, and half of a character (a lone UTF-16 surrogate, as left by a text cut in the middle of an emoji) has no UTF-8 form: it would be stored as U+FFFD, and what a diver typed would change without a word. So every text that the layer writes (the keys, names and options of a model and a unit, the keys, factors and units of a cell type and its levels, the key, version and body of a definition, the diver's name and the copy of the levels given to `startRun`, the notes, location and buddy, a step key, a value key, a battery name, the text of a value, the cause and the texts of a limit of a warning, the reason of an abort) is refused with an `ArgumentError`, before anything is written, when it holds a lone surrogate. The error does not hold the text. NUL, the control characters and every character outside the basic plane are stored as they are, and match. It is the SHA-256 of the canonical form below, written as 64 lowercase hexadecimal digits in `runs.content_hash`, beside `runs.content_hash_form`, the version of the canonical form, today 1. A `CHECK` holds both present exactly when the run is completed or aborted.

**What it detects, and what it does not.** A hash is not a signature. It detects a record that changed after it was closed by any way that does not also write the hash: a migration that dropped, added or rewrote rows of a closed run (not one that only reordered the rows of the run tables, or numbered them again: the form depends on neither; see "Identifiers in the form" below), an import of a file whose runs were altered, a tool that changed a value behind the triggers. It does not detect someone who changes the file and writes the hash again: the function and the form are public, in this file and in `lib/data/db/run_hash.dart`, and nothing secret goes into the hash. Nor, being one hash per run, a run that is gone: a closed run deleted whole, or set back to in progress with its hash removed, leaves no hash to check; only the number of runs checked, which the verification returns, shows it. A run set back to in progress that keeps its hash is checked, and found. It is the check that M11 runs after an import (plan, M11: "exports, wipes, imports and compares every run with its hash").

**Checking.** `verifyRunHash(runId)` checks one completed or aborted run (or one that says it is in progress but holds a hash or its form), `verifyClosedRunHashes()` every such run; the first gives null or the `RunHashMismatch`, the second how many runs it checked and the list of mismatches. Neither writes anything (one read transaction). The runs to check are listed by their identifiers only, chosen by SQLite (no text of a run is decoded to list it), and each run is then read alone. A run whose form this version does not know, or whose content cannot be read (bytes that are not UTF-8 in any of its texts or of its rows, a frozen copy that cannot be read, a copy of the hardware options that is not a JSON array of texts), is a mismatch with no computed hash, and the other runs are still checked: one damaged run never hides the report on the others (M11 runs this check on an imported file; review of the hash, M2). Only a failure of SQLite itself (the file, not one run) is thrown, as a `DatabaseFailureException`.

**Version 1 of the canonical form** is defined by the list of fields below, in this order, over the plain values of `run_hash.dart` (`HashedRun`, `HashedAnswer`, `HashedValue`, `HashedWarning`), not by the columns as they stand. One private reader of `drift_local_database.dart` (`_hashedRun`) fills those values from today's columns, word for word as stored (a status or a date is the stored text, not a parsed value). A later schema that renames a column or rebuilds a table changes that reader, never the form, so every hash of version 1 can still be checked; a change of the form is a version 2 beside it, and version 1 is never changed (a test pins the hash of an invented run).

The bytes are the UTF-8 of the JSON text `["universal-ccr-checklist closed run",1,[run],[answers],[values],[warnings]]`, written by `canonicalJson` of `run_hash.dart`: no space; `null`; an integer in decimal; a text between `"`, where `"` and `\` are escaped by `\`, and each character below U+0020 and each lone surrogate is `\u` and four lowercase hexadecimal digits, every other character being itself. `[run]` holds the fields `run.*` in their order. Each of `[answers]`, `[values]` and `[warnings]` holds one list per row, the fields in their order, and is sorted by the UTF-8 bytes of the JSON text of each list: the order of the rows, and their identifiers, change nothing.

**Identifiers in the form.** Two kinds of identifiers, treated apart (review of the hash, M4). The identifiers of what the run points to outside the run tables are in the form: `run.unitId`, `run.definitionId` and `value.cellId` are the row identifiers of the unit, the definition and the cell, and the triggers of "What a run points to" refuse a new key for any of them while a run points to it, on any connection. So a migration or an import that numbered them again, every pointer followed, is reported as a change of every run that points to them: the M11 import replaces the whole file and keeps them. The identifiers of the rows of the run tables (`runs.id`, `answers.id`, `answer_values.id`, `recorded_warnings.id`) are not in the form: numbering them again, every pointer followed, is not seen. A test shows both.

A pointer to another row of the run is written by what identifies that row in the run, not by its identifier: an answer by its step key, a value by its step key, value key, cell and battery (its unique subject); a pointer that finds no row is the empty list `[]`, which no key can be (a key is a text; a pointer that finds its row is a text or a list that is not empty) and which no closing writes.

Fields of version 1:

| Field | What | Read today from |
|---|---|---|
| `run.unitId` | the unit of the run: its row identifier, which the triggers keep ("Identifiers in the form") | `runs.unit_id` |
| `run.definitionId` | its definition: its row identifier, which the triggers keep | `runs.definition_id` |
| `run.status` | `completed` or `aborted` | `runs.status` |
| `run.abortReason` | the reason of an abort, or null | `runs.abort_reason` |
| `run.date` | `YYYY-MM-DD` | `runs.run_date` |
| `run.time` | `HH:MM`, or null | `runs.run_time` |
| `run.diverName` | text or null | `runs.diver_name` |
| `run.origin` | `app`, `typed`, `scanned` | `runs.origin` |
| `run.notes` | text or null | `runs.notes` |
| `run.location` | text or null | `runs.location` |
| `run.buddy` | text or null | `runs.buddy` |
| `run.definitionJson` | the frozen checklist, the exact text stored | `runs.definition_json` |
| `run.cellTypesJson` | the frozen levels, the exact text stored | `runs.cell_types_json` |
| `run.altered` | 0 or 1 | `runs.altered` |
| `run.definitionOrigin` | `shipped`, `created`, `imported` | `runs.definition_origin` |
| `run.unitCellCount` | the number of cells of the unit at the start | `runs.unit_cell_count` |
| `run.unitHardwareOptions` | a list of the option keys, sorted by their UTF-8 bytes (not the stored text: see below) | `runs.unit_hardware_options_json` |
| `run.startedAt` | milliseconds since 1970-01-01 UTC | `runs.started_at` |
| `run.lastChangedAt` | the instant of closing, as above | `runs.last_changed_at` |
| `answer.stepKey` | the step | `answers.step_key` |
| `answer.state` | `not_answered`, `passed`, `failed`, `skipped` | `answers.state` |
| `answer.timerStartedAt` | milliseconds, or null | `answers.timer_started_at` |
| `answer.heldMs` | milliseconds, or null | `answers.held_ms` |
| `value.answer` | the step key of its answer | `answer_values.answer_id` |
| `value.valueKey` | the value in its step | `answer_values.value_key` |
| `value.cellId` | the identity of its cell (its row identifier, which the triggers keep), or null | `answer_values.cell_id` |
| `value.cellPosition` | the position of the cell when written, or null | `answer_values.cell_position` |
| `value.cellTypeKey` | the key of its type when written, or null | `answer_values.cell_type_key` |
| `value.cellTechnology` | `galvanic`, `solidState`, or null | `answer_values.cell_technology` |
| `value.batteryName` | the battery, or null | `answer_values.battery_name` |
| `value.numberUnscaled` | the number as a scaled integer, or null | `answer_values.number_unscaled` |
| `value.numberScale` | its scale, or null (1.50 and 1.5 differ) | `answer_values.number_scale` |
| `value.text` | text or null | `answer_values.text_value` |
| `warning.answer` | null, or a list of the step key of its answer | `recorded_warnings.answer_id` |
| `warning.value` | null, or the list (step key, value key, cell, battery) of its value | `recorded_warnings.answer_value_id` |
| `warning.level` | `info`, `warning`, `critical` | `recorded_warnings.level` |
| `warning.cause` | its cause | `recorded_warnings.cause` |
| `warning.limitKey` | text or null | `recorded_warnings.limit_key` |
| `warning.limitSide` | `low`, `high`, or null | `recorded_warnings.limit_side` |
| `warning.limitUnscaled` | integer or null | `recorded_warnings.limit_unscaled` |
| `warning.limitScale` | integer or null | `recorded_warnings.limit_scale` |
| `warning.limitUnit` | text or null | `recorded_warnings.limit_unit` |
| `warning.limitNumberRaisesLevel` | 0, 1 or null | `recorded_warnings.limit_number_raises_level` |
| `warning.limitSource` | text or null | `recorded_warnings.limit_source` |
| `warning.limitEditedByUser` | 0 or 1 | `recorded_warnings.limit_edited_by_user` |

Which rows are the run's: `answers`, `answer_values` and `recorded_warnings` whose `run_id` is the run's. A row moved to another run changes both hashes.

Left out, each for its reason:

| Column | Why |
|---|---|
| `runs.id` | the key of the row, not its content: the hash is stored in the row it describes, and the rows of the run tables are identified in the form by their content ("Identifiers in the form"; what the run points to is in it) |
| `runs.content_hash` | the hash itself |
| `runs.content_hash_form` | stored beside the hash: it chooses the form, and a different form gives different bytes anyway |
| `answers.id` | a key: an answer is identified in its run by its step key, which is in the form; a value or a warning that points to another answer changes the form through `value.answer` and `warning.answer` |
| `answer_values.id` | a key: a value is identified by its subject, which is in the form; a warning that points to another value changes `warning.value` |
| `recorded_warnings.id` | a key: nothing points to a warning |

The instant of the last change is kept in (`run.lastChangedAt`): for a closed run it is the instant it was closed, written in the same update as the hash.

**Why the hardware options are hashed as a set, not as the stored text** (review of the hash, S2). The two other frozen copies, the checklist and the levels, are documents that the layer does not read: the exact text is the copy, and it is hashed as stored. The options are a set of keys, which the run shows as a set (`RunRow.unitHardwareOptions`) and which the trigger compares to the unit as a set. The form holds that set, as a list of the texts sorted by their bytes, each as often as it is stored: a key added, removed, changed or written twice is found; the same keys written with other spaces, other JSON escapes or in another order are the same record and are not. This keeps version 1 of the form computable by a later version that keeps the options otherwise (in a table of their own, for example), which would have no stored text to hash.

Tests: `test/data/db/run_hash_test.dart` holds this list equal to `runHashFieldsV1`, changes each field in turn and expects another hash, and pins the hash of an invented run; `test/data/db/run_hash_storage_test.dart` changes every column of every run table of a closed run, but those left out above, from a raw connection with the triggers dropped, and expects the verification to find the run, puts bytes that are not UTF-8 in a run, in a row of it and in a frozen copy, and numbers the identifiers of both kinds again; `test/data/db/stored_texts_test.dart` refuses half of a character in every text the layer writes, and rolls back a closing whose run the database changed; `test/data/migration_test.dart` checks every hash, and that every hashed field still holds a value, after the upgrade from the kept file of each version and after the rebuild of `runs`.

## Errors

No type of drift or sqlite3 leaves the interface. `LocalDatabase` throws the exceptions of `local_database.dart`, read from the SQLite error itself (its extended result code and the start of its message, never the text of a drift error, which holds the values of the statement):

| Exception | When |
|---|---|
| `ClosedRunException` | A trigger of immutability refused the write (result code 1811, `SQLITE_CONSTRAINT_TRIGGER`, and a message that starts with `closed run is immutable`). |
| `RunAlreadyInProgressException` | The unique index of the runs in progress refused a second one. |
| `ConstraintViolationException` with its `ConstraintKind` | A foreign key, a `CHECK`, a unique key, a `NOT NULL`, or another trigger of the schema (`rule`, with its message). |
| `DatabaseFailureException` | Anything else: the name of the type of its cause, its text and its stack, as plain values. |

The layer's own errors stay what they are: a `StateError` for a row that does not exist, an `ArgumentError` for a number that does not fit, thrown before anything is written. Each method says what it throws.

## Saving

One transaction per field change: each write method of `LocalDatabase` (`saveStepState`, `saveStepTimer`, `saveValue`, `saveRunText`, `saveRunDateTime`, `recordWarning`, `completeRun`, `abortRun`) is one transaction, which also writes `last_changed_at` of the run (default P29 counts the 6 hours from it); a test checks every one of them. A write that fails in the middle leaves nothing behind (tested for `saveValue` and `recordWarning`). A test writes, reads the values from a second, independent connection before the first one is closed, closes the file, reopens it and finds them again. The timing of a durable write on a phone is the next wave (`integration_test/durable_saving_test.dart`, gate of M2).

## Adding a schema version

drift's own scaffold ([drift migrations](https://drift.simonbinder.eu/migrations/)):

1. Change `schema.drift`, and raise `schemaVersion` in `app_database.dart`.
2. Keep the new schema: `dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/app_database/`, and commit the new `drift_schema_vN.json`. Never edit a kept file. `tools/check.sh` fails while the current schema differs from the kept file of its version.
3. Generate the step helpers, `dart run drift_dev schema steps drift_schemas/app_database/ lib/data/db/schema_versions.g.dart`, add that command to the database step of `tools/check.sh`, and write the step from N-1 to N in a `migration` getter of `AppDriftDatabase`, which imports `schema_upgrade.dart` (the only file of `lib/data/db` allowed to):

   ```dart
   @override
   MigrationStrategy get migration => MigrationStrategy(
     onUpgrade: (m, from, to) => upgradeSchema(this, () async {
       await m.runMigrationSteps(from: from, to: to, steps: migrationSteps(/* from1To2: ... */));
       await recreateTriggersAndViews(m);
     }),
   );
   ```

4. **A step that rebuilds a run table** (any change that SQLite's `ALTER TABLE` cannot make: a column's type or constraint, a `CHECK`, a foreign key) calls `rebuildTable(m, table)` inside `upgradeSchema`, and the migration ends with `recreateTriggersAndViews(m)`. What `schema_upgrade.dart` does, and the parts of drift 2.35.4 it rests on (`lib/src/runtime/query_builder/migration.dart` in the pub cache):
   - **Foreign keys off, before the transaction.** With them on, `DROP TABLE` first deletes every row of the table: with the cascades of the first version, that wiped the answers, values and warnings of every closed run (schema review, M1); without them, it now fails. `upgradeSchema` sets `PRAGMA foreign_keys = OFF` before its transaction and reads it back, since the pragma does nothing inside a transaction (it throws when it did not take). drift does the same: `alterTable` reads `PRAGMA foreign_keys` and, "if (foreignKeysEnabled)", runs "PRAGMA foreign_keys = OFF;" before its own transaction (lines 161-171), and the doc comment of `runMigrationSteps` gives the pattern `customStatement('PRAGMA foreign_keys = OFF')`, then `transaction(() => m.runMigrationSteps(...))`, then `PRAGMA foreign_key_check`, then `customStatement('PRAGMA foreign_keys = ON;')` (lines 594-614).
   - **No row points to nothing before they are set on again.** drift's doc comment only asserts `PRAGMA foreign_key_check` in debug mode (lines 608-611), and `alterTable` says "We don't currently check step 9 and 10" (line 308). `upgradeSchema` runs `PRAGMA foreign_key_check` inside its transaction, before the commit, and throws when it returns a row: nothing of the migration is then kept. It sets `foreign_keys = ON` again in a `finally`, and reads it back.
   - **The rebuild.** `rebuildTable` uses drift's `alterTable(TableMigration(table))`, which "will run the 12 step procedure recommended by sqlite" (lines 139-160): it creates `tmp_for_copy_<table>` with the current definition, copies every row, drops the old table, renames the copy, and, "Step 8: Re-create associated indexes, triggers and views", recreates those of that table from their old text (lines 176-306). It keeps the `id` of every row, so every foreign key still points to the same row.
   - **The view `battery_values`.** On its usual path `alterTable` drops no view: it sets `pragma legacy_alter_table = 1` before renaming the copy (lines 259-266), so that SQLite does not check the views against the schema it is rebuilding, and sets it back after the rename (line 300); only when that pragma cannot be written does it drop every view and create it again (lines 267-291). Its step 8 recreates only what has the rebuilt table as `tbl_name` (line 184), which a view never has, so the view is kept as it was. The error of the schema review, M1 ("error in view battery_values: no such table: main.runs"), came from a rebuild in raw SQL without that pragma, not from drift. `rebuildTable` still drops every view first, so that the procedure does not rest on that pragma and on a helper whose doc says it "does not reliably handle views at the moment" (lines 156-157); with the SQLite of this project that drop changes nothing a test can see, and `recreateTriggersAndViews` creates the view again at the end.
   - **The triggers and the view, recreated.** The triggers of a run table read the other run tables; `alterTable` only recreates those whose `tbl_name` is the rebuilt table, from their old text. `recreateTriggersAndViews` drops and creates every trigger and view of the current schema, as drift's `recreateAllViews` does for views (lines 104-117), so the file ends with them exactly as the new version writes them.
   - **No other code may do this.** The source check of `test/data/immutability_test.dart` exempts `schema_upgrade.dart` and only it, with its four statements; nothing outside `lib/data/db` may import it.
5. `test/data/migration_test.dart` upgrades from every kept version (the list comes from `drift_schemas/`), and for each one copies the **kept file** of that version, `test/data/db/kept/closed_runs_vN.sqlite`, opens it through the layer (which migrates it), checks every hash through `verifyClosedRunHashes` (two runs checked, no mismatch), checks that every hashed field of each closed run still holds a value (`expectEveryHashedFieldHolds`: a migration that loses a field then fails twice), and validates the schema. `keptFileOfVersion` fails for a version that has no kept file.
   - **The kept file.** A database written by the layer of version N, holding a completed, an aborted and an open run in which every hashed field holds a value (the fixture `makeFixture` of `test/data/immutability_test.dart`, with `closedRun` of `test/data/db/support.dart`), with the hashes that the code of version N computed and stored. It is written once, on request, by `flutter test --dart-define=WRITE_KEPT_FILE=true test/data/db/kept/kept_file_test.dart`, which refuses to write over a kept file (run by `tools/check.sh` without that define, the same test only checks that the kept file of the current version exists: `tools/test_report.py` refuses a file of tests that is not run); then committed with the schema of version N. **Its stored hashes are never computed again**, by any later version: the migration test of version N+1, and of every later one, starts from it, so that the hashes it checks are those of the code that wrote the runs, and a reader of version N+1 that misreads a field cannot agree with itself. Never edit a kept file, as a kept schema. While version 1 is still the current version and no tester holds data (as in the second wave of M2), a change of schema version 1 is dumped again in `drift_schema_v1.json`, and the kept file of version 1 is deleted and written again by the same command, in the same commit.
   - **The words of version 1.** The canonical form holds the words as version 1 stores them: the statuses (`in_progress`, `completed`, `aborted`), the states of an answer, the origins, the levels, the sides, the kinds of a cell. A later version that renames a stored word maps it back to the word of version 1 in `_hashedRun`, so that every hash of version 1 can still be checked.
   - Add a case that starts from a copy of the kept file of version N-1 (never from runs written in raw SQL with `verifier.schemaAt(N - 1)`: their hashes would have to be computed by the code of version N, which would then check itself), migrates it, and compares every row of every run table, every trigger, the view and the indexes before and after, checks every stored hash, and that the triggers refuse a change again. The test "a migration that rebuilds the table runs" already does this for a rebuild of `runs` through drift's own upgrade path (a version N+1 of the current schema whose `onUpgrade` is the procedure above), and two others show that a migration that leaves a row pointing to nothing, or whose step throws after a table was rebuilt, is rolled back: every row of every table, the view and every trigger are as before, nothing points to nothing, and the foreign keys are on again. That test rebuilds `runs` into the same schema, and `alterTable` recreates the triggers of `runs` from their old text, so it cannot see a trigger that `recreateTriggersAndViews` fails to recreate: the migration test of the first real schema change must change the text of a trigger in the file of version N-1 before migrating, and check that the file ends with the text of version N.

## Decisions taken

| # | Decision | Why |
|---|---|---|
| 1 | The schema is written in SQL, in a `.drift` file, not in Dart table classes. | Triggers, `STRICT`, `CHECK` and partial indexes live there, and the file is readable by anyone who opens the database. |
| 2 | No `drift_flutter`: our own opener on `NativeDatabase.createInBackground`. | `drift_flutter` 0.3.1 opens the database the same way: it sets `sqlite3.tempDirectory`, then calls `NativeDatabase.createBackgroundConnection` (its `lib/src/native.dart`, lines 56-70 and 130-136). What it adds is not used here: a default folder and a temporary folder found through `path_provider` (the caller gives both), one connection shared across isolates through `IsolateNameServer`, the web. It would bring `path_provider` and two packages that "no longer do anything" (`sqlite3_flutter_libs 0.6.0+eol`, `sqlcipher_flutter_libs 0.7.0+eol`, its `pubspec.yaml`, lines 27-31; storage.md section 1). storage.md section 1 recommended it: the main session records the change. |
| 3 | An answer is split in two tables: `answers` (one per step: the state and the timer) and `answer_values` (one per value and subject). | A step can hold several values: one per cell, a choice and a number, a typed text. |
| 4 | A value may hold a number and a text at the same time. | What the run screen keeps while a number is being typed (for example "9.") is decided in M5; the column is there. |
| 5 | Each child table of a run carries `run_id`, tied to its parent by a composite foreign key. | Every trigger reads the status of its run in one lookup, and a row cannot point to an answer of another run. |
| 6 | The insert and update triggers also refuse to replace an existing row of a closed run, or to point a warning to an answer or value of one, beside `recursive_triggers = ON` and the foreign keys. | The protection of the run tables then holds on any connection, also one that set neither pragma. What a run points to (its unit, its definition, a cell, the model of its unit) is protected by triggers too since the second wave, on any connection ("What a run points to"; decision 18). |
| 7 | A completed or aborted run must have a hash, and every run the frozen copy of its cell-type levels: `completeRun` and `abortRun` compute the hash (second wave: they no longer take it); `startRun` takes the copy, which is `NOT NULL` from the start. | The copy of the levels is taken when the run starts, as the frozen copy of the definition is (decision D23, by analogy with default P26 of the plan: "a run in progress finishes on the version it started with"), so a run can always be completed or aborted (REQUIREMENTS.md: "The diver can abort at any moment."). The hash is written in the one update that closes the run, which the triggers allow. |
| 8 | At most one run in progress, by a unique partial index. | "One checklist at a time"; storage.md section 3 proposes it. |
| 9 | A unit's number of cells, and its hardware options, are checked against its model by foreign keys; a cell's position by a trigger, and a unit's number of cells against its cells by another. | Safe side: a unit cannot hold a number of cells its model does not allow, nor a cell beyond its number of cells. |
| 10 | Generated code is not committed; `tools/check.sh` regenerates it; the coverage leaves out `lib/data/db/*.g.dart` (the files of that folder only, as `.gitignore`). | The plan, "How step 7 is run"; default P18. |
| 10b | The database step of `tools/check.sh` also dumps the current schema and compares it with the kept file of its version. | A change of the schema without a new version would otherwise pass, and the migration test would test nothing. It is a check beyond regenerating: the main session may keep or remove it. |
| 11 | The manufacture date is stored as text `YYYY-MM` or `YYYY-MM-DD`; `ManufactureDate` lives in `lib/data/db`. | REQUIREMENTS.md: "the manufacture date is just a year and a month, with no day". It may move to `lib/core/dates` when another part needs it. |
| 12 | Instants and durations are whole milliseconds, in UTC. | No floating point column; enough for a timer. |
| 13 | No `ON DELETE CASCADE` towards or between run tables; `cancelRun` deletes the rows of a run explicitly. | A rebuild with foreign keys on then fails loudly instead of wiping the closed runs. |
| 14 | The kinds of source and the units are free text; the other words of the file format have a `CHECK`. | See "One vocabulary with the file format". |
| 15 | The errors are mapped in `drift_local_database.dart`, on the extended result code and the message of SQLite. | The text of a drift error holds the values of the statement, which a diver types. |
| 16 | The value types copy their sets and lists into unmodifiable ones, and compare by value (a number with its scale). | They cross into the repositories of the next wave, which compare rows. |
| 17 | Second wave. What a run freezes is kept in columns (`runs.definition_origin`, `unit_cell_count`; `answer_values.cell_position`, `cell_type_key`, `cell_technology`), and the unit's hardware options in one JSON text column (`runs.unit_hardware_options_json`). The name of a unit and the dates of a cell are not frozen. | Columns can be read by any SQLite tool (REQUIREMENTS.md: "I would like the data to be as open as possible") and queried by the statistics (the position of a value at its time), held by `CHECK`, and compared to their rows by a trigger. The options are a set read as a whole: a child table would be one more run table, with its three triggers and its rows in the hash, for nothing that a JSON array cannot hold. The name and the dates are corrections that M4 must allow; a past record then shows the corrected value, and its recorded warnings keep what judged it. |
| 18 | Second wave. Triggers protect what a run points to on any connection: its unit, its definition, the cell of each value, and also the model of its unit (schema review M2 probed it too). `cell_types` and `cell_type_levels` are left to the foreign keys. | A model given another key on a connection without foreign keys leaves the unit and the definition of a closed run pointing to nothing. No run row points to a cell type: the run freezes the levels and each value the key and kind of its type. |
| 19 | Second wave. `startRun` throws a `StateError` for a unit that does not exist, as it already did for a definition that does not exist (before: a foreign key error). | It must read the unit to copy its number of cells and options; it reads it first. |
| 20 | Second wave. The canonical form is a JSON array written by a function of ours (`canonicalJson`), not by `jsonEncode`; the rows of the run tables are sorted by their bytes and point to each other by their keys in the run, never by their row identifiers; the identifiers of what the run points to (`run.unitId`, `run.definitionId`, `value.cellId`) are in it; the instant of closing is in it. | A form that a library may write otherwise one day could not be checked again. The rows of the run tables are identified by their content, so numbering them again changes nothing. The unit, the definition and the cell are identified by their row identifiers, which the triggers keep (a new key is refused while a run points to the row): numbering them again is reported as a change ("Identifiers in the form"). The closing instant is part of the record and is written in the same update as the hash. |
| 21 | Second wave. `verifyClosedRunHashes` returns how many runs it checked beside the mismatches. | An empty list of mismatches also comes from a check that read nothing: the tests assert the count. |
| 22 | Correction round. Every text the layer writes is refused with an `ArgumentError` when it holds a lone surrogate, rather than stored as SQLite would (U+FFFD); and the closing reads the run back in its transaction and rolls back when it does not hold what was hashed. | What a diver typed is never silently changed; the read-back makes "a run closed by the layer matches its hash" hold by construction, whatever else could make the stored content differ from the content hashed. |
| 23 | Correction round. The verification treats a failure to read one run (any error but one of SQLite itself) as a mismatch with no computed hash; an error of SQLite (the file, the connection) is thrown. | A damaged run must not hide the others; a file that cannot be read must not be reported as every run altered. |
| 24 | Correction round. `startRun` copies the body of the definition into the run (`NewRun.definitionJson` is gone); a trigger holds the copy equal to the body when the run starts and keeps it while the run is in progress. The copy of the levels stays given by the caller and open (D23). | Default P26 of the plan, "a run in progress finishes on the version it started with"; review of the frozen copies, S1. |
| 25 | Correction round. The key of a run in progress never changes, and no run is inserted under the key of a run in progress or of rows of the run tables; the second check is an `AFTER INSERT` trigger. | Review of the frozen copies, M1. SQLite gives a key it chooses only after the `BEFORE` triggers. |
| 26 | Correction round. The hardware options stay hashed as a sorted list of texts, not as the stored text. | See "Why the hardware options are hashed as a set". The form of version 1 and its pinned hash are unchanged. |
| 27 | Correction round. A kept file of each schema version, written by the layer of that version, is committed in `test/data/db/kept/` as a binary SQLite file, written once by a test run on request (`--dart-define=WRITE_KEPT_FILE=true`), which otherwise only checks that the file exists. | The migration test needs hashes stored by the code that wrote the runs (review of the hash, S1); the file the layer wrote is the most faithful copy of what a diver's phone holds, and a SQL dump would be read back by another code path. |
