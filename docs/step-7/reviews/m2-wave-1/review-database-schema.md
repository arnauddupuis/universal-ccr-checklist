# Review of M2, wave 1, database task: schema and immutability in the database

## 1. What I reviewed

- **Commit:** 4f60c44 (`4f60c445876ed4243886372211b3134a64edf68d`), branch `worktree-wf_99638254-8b2-1`. It is two commits (2e345e8, 4f60c44) on top of 411b95f.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1-db-a`, detached.
- **Brief:** `tools/workflows/m2-data-layer-wave-1.js` (COMMON and TASK_DB).
- **Author's report:** `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave1-report-1.md`. I read it and trusted none of its claims.
- **Read whole:** `lib/data/db/schema.drift`, `docs/step-7/database.md`, `test/data/immutability_test.dart`, `test/data/migration_test.dart`, `test/data/db/schema_test.dart`, `test/data/db/support.dart`, `lib/data/db/manufacture_date.dart`, the diff of `tools/`, `.gitignore`, `build.yaml` and `pubspec.yaml`.
- **Read in part:** `lib/data/db/drift_local_database.dart` (addCell, editLevel, startRun, saveValue, recordWarning, completeRun, abortRun, warningsOf).

## 2. Checks

| Check | Result | Exit |
|---|---|---|
| `git status --short`, before anything | empty | |
| `bash tools/check.sh` in my checkout | analysis: `No issues found!`; unit and widget tests: `00:11 +537 ~1: All tests passed!`; coverage: `1371 of 1377 lines = 99.56% (minimum 85%), 40 files under lib/, 7 excluded`; Linux integration: `00:03 +2: All tests passed!`; last line `PASS` | 0 |
| `git status --short`, after check.sh and after my throwaway tests | empty | |
| `python3 -I tools/gate.py M2` | `M2: 16 requirements, 9 not proven`. Not proven: PLAT-07, DATA-04, MOD-03, MOD-04, MOD-05, FIELD-01, FIELD-02, FIELD-03, FIELD-08. Named: DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37. | 1 |

**Not run:**
- The device part of the gate: `integration_test/durable_saving_test.dart` (durable save timed on a device). It is the second wave, and it is for the device-tester.
- The hash checks of the migration test. They are the second wave.

**How my SQL attacks ran:**
- On Python's SQLite 3.50.2, not on the SQLite that `package:sqlite3` bundles (3.54).
- On a file built from the text of `schema.drift` (with `AS XRecord` stripped), not on a file made by drift.
- `check.sh` compares the dump of drift with the kept v1 file, so the DDL is the same. Builder and attacks: `/tmp/claude-1000/rev-m2w1-dba/build.py`, `attack.py`, `a1.sql`, `a2.sql`, `a3.sql`.
- The probes of the gate test and of `validateDatabaseSchema` ran in Dart, through `flutter test` on the real drift-made file: `/tmp/claude-1000/rev-m2w1-dba/dart/`.

### Item 1: attacks on a completed run (id 1) and an aborted run (id 2), each with answers, values (cell and battery) and a warning

Every statement was run in four modes: foreign_keys ON or OFF, crossed with recursive_triggers ON or OFF. **Proven: no statement on a run table changed any row of a closed run, in any of the four modes.** Every refusal came from a trigger (`closed run is immutable: <table>`) or a foreign key, never from a syntax error.

| Attempt | FK on, rec off/on | FK off, rec off/on |
|---|---|---|
| UPDATE of runs: status back to `in_progress` (with or without hash), notes, run_date, content_hash, altered, id | refused | refused |
| DELETE of one closed run, or of all runs | refused | refused |
| REPLACE / INSERT OR REPLACE of a closed run id | refused | refused |
| UPSERT `ON CONFLICT(id) DO UPDATE`, `ON CONFLICT DO NOTHING` | refused (the BEFORE INSERT trigger fires) | refused |
| UPDATE OR REPLACE of the open run to the id of a closed run | refused | refused |
| UPDATE OR IGNORE / OR FAIL / OR ROLLBACK on closed rows | refused | refused |
| answers: update of state, held_ms, run_id (out of and into a closed run), id; delete; a new row; INSERT OR REPLACE by id or by (run_id, step_key); upsert; UPDATE OR REPLACE to a closed id; INSERT OR IGNORE | refused | refused |
| answer_values: update of number, cell_id, run_id/answer_id (both directions); delete; insert into a closed answer (also with run_id of the open run); REPLACE by id or by the subject index; upsert; UPDATE OR REPLACE onto a closed subject | refused | refused |
| recorded_warnings: update of level, run_id; delete; insert into a closed run; REPLACE by id | refused | refused |
| A warning of the open run pointing to an answer or value of a closed run (INSERT, or UPDATE answer_id) | refused by FK | **accepted.** It leaves an FK violation. `warningsOf` selects by run_id (`drift_local_database.dart:583`), so the closed record does not show it. |
| DELETE units / models / checklist_definitions / cells / cell_types that a closed run uses | refused by FK | **accepted.** `PRAGMA foreign_key_check` gives 2 to 6 violations. The run then points to nothing: no unit, no definition row, a value with no cell. |
| UPDATE of the id of those parents (re-key) | refused by FK | **accepted**: dangling pointers, as above |
| UPDATE cells: position, unit_id, cell_type_id, manufacture and installation dates; `REPLACE INTO cells` | **accepted** | **accepted** |
| UPDATE units: name, cell_count; model_id (once its options are gone); `REPLACE INTO units` | **accepted**. The REPLACE also cascades away the unit's hardware options: `unit_hardware_options` was empty after it. | **accepted** |
| UPDATE models.model_key; UPDATE / REPLACE checklist_definitions (body, version, kind, origin, altered) | accepted. The run's own `definition_json` and `altered` protect the record. | accepted |
| cell_type_levels: UPDATE or DELETE; cell_types.technology | accepted. The record is protected only if `runs.cell_types_json` is set (see M3). | accepted |

**Closing and reopening a run:**
- A closed run cannot be reopened.
- No row can be added to a closed run.
- A run in progress closes with only a non-empty hash. `cell_types_json` may stay NULL, and `definition_json='[]'` is accepted.
- A run can be INSERTed directly as `completed`, with no answers at all.
- A run can start on a definition of kind `reminder` that belongs to another model than its unit. Accepted with FK on.

### Item 2: does the gate test do what the gate says?

I ran `missingTriggers` and `runTables` of the real test (`/tmp/claude-1000/rev-m2w1-dba/dart/gate_probe_test.dart`).
- **Probe A:** a new table `run_photos (run_id INTEGER NOT NULL)` with no REFERENCES. Result: `runTables={runs, answers, answer_values, recorded_warnings}`, `missing=[]`. **Not detected.**
- **Probe B:** the runs UPDATE trigger replaced by one with `WHEN 0 AND OLD.status IN ('completed', 'aborted')`. Result: `missing=[]`, and an UPDATE of notes on the completed run went through. The text check passes it, but the behavioural loop of the same file (`expectRefused` on an UPDATE of each row) would fail. **Caught by the file.**
- **Probe C:** a new table with REFERENCES and only an UPDATE trigger. Result: `missing=[run_photos BEFORE INSERT, run_photos BEFORE DELETE]`. **Caught.**
- **Probe D:** an answers UPDATE trigger that only fires when `NEW.state = 'x'`. The text check passes it; the behavioural loop catches it for existing tables.
- **`validateDatabaseSchema()`** on a file with `answers_closed_no_delete` dropped fails with `comparing answers_closed_no_delete: The actual schema does not contain anything with this name`. **Caught.**

### Item 5: migrations

- The kept `drift_schemas/app_database/drift_schema_v1.json` holds 13 tables, 2 indexes, 1 view and 14 triggers. `check.sh` dumps the current schema and compares it byte for byte with that file (`cmp`, tools/check.sh:93-95), and that step passed. So the kept v1 is the schema of `schema.drift`, triggers included.

## 3. Findings

### Must be corrected before the merge

**M1. `database.md`, "Adding a schema version", leads a migration that rebuilds `runs` to delete the history of every closed run, and the source check of the no-bypass test forbids the one fix.** Proven in raw SQLite; not yet run through drift's own rebuild.
- **What happens:** with `foreign_keys = ON`, `DROP TABLE runs` does an implicit DELETE that fires no trigger and runs the `ON DELETE CASCADE` of answers, values and warnings (schema.drift:152, 166, 177, 187, 203, 204). A table rebuild drops the old table.
- **Evidence:** `/tmp/claude-1000/rev-m2w1-dba` probe, base file with closed runs. Counts of (answers, values, warnings) before: `[3, 5, 3]`.
  - Only the 3 triggers of runs dropped, then `DROP TABLE runs` with FK ON: `[0, 0, 0]`. The child triggers did not stop it.
  - `DROP TABLE runs` with no trigger dropped, FK ON: also `[0, 0, 0]`.
  - With FK OFF: `[3, 5, 3]`.
  - `ALTER TABLE runs_new RENAME TO runs` failed: `error in view battery_values: no such table: main.runs`.
- **Why the documented path does not work:**
  - `open_local_database.dart:54` sets `foreign_keys = ON` in the setup, before drift runs migrations.
  - `database.md:80` says only "drops its triggers first and recreates them".
  - `immutability_test.dart:446-449` fails on any `foreign_keys = off` in `lib/data/db`.
- **Correction:**
  - In database.md step 3, say that a rebuild of a run table must run with foreign keys off: set before the transaction, `PRAGMA foreign_key_check` empty before they are set on again. Also say that the view `battery_values` must be dropped and recreated.
  - Name the one migration file that the source check exempts, and how.
  - In step 4, say that the migration test compares every row of the closed runs, not only the hashes.
  - It is cheap now, and it is the brief's item 4 ("say in database.md how the next schema version is added") and the plan's "Upgrades".

**M2. `database.md:51` claims something false, and so does decision 6 (`database.md:92`).**
- **The claims:** line 51 says "nothing that a run points to (its unit, its definition, a cell of a value) can be deleted while the run exists". Decision 6 says "The protection then holds on any connection, also one that did not set the pragma".
- **Proven false:** on a connection with `foreign_keys` off (SQLite's default, so any plain SQLite tool: DATA-07 "open data"), the following all succeed:
  - `DELETE FROM units WHERE id=1` (6 FK violations)
  - `DELETE FROM cells WHERE id=1`
  - `DELETE FROM checklist_definitions WHERE id=1`
  - `DELETE FROM cell_types`, `DELETE FROM models`
  - the re-key of each of them
- **The test only covers the safe case:** `immutability_test.dart:352-365` ("cannot be deleted from under it") only runs with `PRAGMA foreign_keys = ON`.
- **Correction:** either add BEFORE DELETE and `BEFORE UPDATE OF id` triggers on units, cells, checklist_definitions, models and cell_types, refusing when a completed or aborted run (or one of its values) points to the row, and run that test with foreign_keys OFF too; or qualify both sentences ("on the application's own connection").

**M3. `runs.cell_types_json` may be NULL on a completed or aborted run** (schema.drift:137, 142; `support.dart:134-144` never sets it, so every closed run of the tests has none).
- **What the plan says:** "Technical choices", Immutability: "each run stores a hash of its content and a frozen copy of the checklist and limits it was run with"; and "A later edit of a checklist or of a cell-type level must not change what a past record shows".
- **Proven:** `UPDATE runs SET status='aborted', content_hash='h', cell_types_json=NULL WHERE id=3` is accepted. Cell-type levels stay freely editable and deletable (`UPDATE cell_type_levels SET value_unscaled=1`, `DELETE FROM cell_type_levels`: OK in all modes).
- **Correction:** require it when a run closes (`CHECK (status = 'in_progress' OR cell_types_json IS NOT NULL)`) or at start (NOT NULL). Make the fixtures set it, and add a test that a closed run without it is refused. If a checklist without cell levels can exist, store an empty JSON array rather than NULL.

### Should be corrected, can be in the second wave

**S1. What a past record shows through its cells and its unit is frozen nowhere.** Proven, with foreign keys ON (the application's own connection).
- **Accepted on cells and units:**
  - `UPDATE cells SET position=3`, `unit_id=2`, `cell_type_id=2`, a change of the dates, and `REPLACE INTO cells (...)` on a cell that a closed value points to;
  - `UPDATE units SET cell_count=4`, a change of `model_id`, and a REPLACE of the unit, which also silently deletes its hardware options.
- **What the past record would then show:** its millivolts at another position, on another unit or another cell type; a number of cells or hardware options different from those it was run with. The steps that depend on hardware and the millivolt blanks of a past run would change.
- **What protects a record today:** the plan's "frozen copy of the definition" covers the definition only. "A value points to the cell, not to its position" protects the identity, not the position. A15 says a cell does not change position or unit in the first version, and nothing enforces it.
- **The layer has no method for these changes today:** only `setCellRemovalDate`. M4 will add cell editing.
- **Correction:**
  - Triggers refusing `UPDATE OF position, unit_id, cell_type_id` on cells, which A15 allows.
  - Freeze the unit's number of cells and its hardware options in the run (columns, or a JSON copy beside `definition_json`), covered by the hash of the next wave.
  - Decide what a past record shows for the cell dates, and say it in database.md.

**S2. A value may point to a cell of another unit than the run's.**
- **Proven:** `INSERT INTO units VALUES (5,2,'other',3); INSERT INTO cells VALUES (7,5,1,1,...); INSERT INTO answer_values VALUES (NULL,3,30,'mv3',7,...)` is OK with FK on. `saveValue` (drift_local_database.dart:401-447) does not check it either.
- **Why it matters:** this bears on MOD-02b ("Its O2 cells and its checklist history belong to it"), which this task's tests name.
- **Correction:** a trigger on answer_values for insert and update of cell_id, checking `cells.unit_id = runs.unit_id`, and a test.

**S3. `runs.altered` is taken from the caller, never from the definition** (`startRun`, drift_local_database.dart:299).
- REQUIREMENTS.md: "Its metadata record that it has been altered by the user, and its records are marked as modified from the original."
- The only test reads `run.altered` as false (local_database_test.dart:310). No test shows that a run of an altered definition is marked.
- **Correction:** copy it from `checklist_definitions.altered` at start (a trigger or `startRun`), and test it.

**S4. The run tables are found only through declared foreign keys** (immutability_test.dart:31-55).
- Probe A shows that a new run table holding a `run_id` with no `REFERENCES` escapes both the trigger check and the behavioural loop. The gate says "lists every run table".
- **Correction:** also list as a run table every table with a column `run_id` or `answer_id` (or fail on such a column with no foreign key). Optionally make the trigger check assert the WHEN clause, not only that the text contains `'completed', 'aborted'`.

**S5. A run can start on a definition of kind `reminder`, and on a definition of another model than its unit's model.** Proven.
- A8 and the plan's "Data model" say: "A reminder is text only: it is never run and nothing is recorded for it", and "Checklists are attached to a model" (MOD-01b).
- **Correction:** a trigger or CHECK on the insert into runs (definition kind `checklist`, same model), and a test.

**S6. A run can be INSERTed directly as completed or aborted.** Proven with `INSERT INTO runs (... status ...) VALUES (50, ..., 'completed', ..., 'h', ...)`.
- Every path of the plan goes through in progress (P1: a scanned sheet under review is the checklist in progress).
- **Correction:** `runs_closed_no_insert` also refuses `NEW.status <> 'in_progress'`. The one exception (the import, which replaces the whole file) needs no statement.

### Remarks

**R1.** The GLOB checks of dates accept dates that do not exist. Proven accepted:
- cells `'2026-13'`, `'2026-99-99'`, `'2026-00-00'`;
- runs `run_date='2026-02-31'`, `run_time='99:99'`.

The Dart layer validates through CalendarDate. Adding `date(x) IS x` to the CHECKs would hold for other tools too.

**R2.** `UPDATE units SET cell_count=1` is accepted while a cell sits at position 3. The position trigger only watches cells (schema.drift:220-230). Mirror it on `UPDATE OF cell_count ON units`.

**R3.** With foreign keys off, a warning of the open run can point to an answer or value of a closed run. `answer_values` got that guard in 4f60c44, `recorded_warnings` did not. The closed record does not show it (warningsOf filters by run_id). Add the same answer and value lookup to the recorded_warnings insert and update triggers.

**R4.** storage.md section 3, point 2: "Definitions are themselves never updated in place: an edit creates a new version." The schema allows any UPDATE of `checklist_definitions`. The layer has no such method today, and the run's frozen copy protects the record. A trigger refusing an update of `body_json` and `version` would hold that rule.

**R5.** The view `battery_values` includes runs in progress. Say whether the statistics read them, or filter on status.

**R6.** `build.yaml` sets `test_dir: test/data/db/drift/`, while check.sh and the tests use `test/data/db/generated/`. One of the two is unused.

**R7.** The migration test of CHK-14/CHK-37 (migration_test.dart:41-82) creates the file with the current code, not from the kept v1 (`verifier.schemaAt(1)`). Today it is the same file. `expect(file.userVersion, 1)` makes it fail at version 2, which forces the rewrite that database.md step 4 describes. Acceptable for this wave.

**R8.** Gate 2 is held: no number or text a diver reads in `lib/data/db/*.dart` or the schema. The level names (info, warning, critical), the sides and the technologies are enumerations, not values. The installation date is never filled by a rule: `addCell` stores what it is given, so R2 is left open.

**R9.** Things I checked and found as the brief asked:
- every table is STRICT and no column is REAL;
- dates are YYYY-MM-DD texts;
- the manufacture date is YYYY-MM or YYYY-MM-DD or empty, and the installation date may be empty;
- the abort reason is optional and only allowed on an aborted run;
- answers have the four states, `timer_started_at` and `held_ms`;
- values are a scaled integer with its scale, and point to a cell or a battery;
- warnings have level, limit, side, unit, source and `limit_edited_by_user`;
- the runs carry `altered`;
- at most one run is in progress.

Nothing stored lacks a source. `models.origin`, `copied_from_id` and `last_changed_at` are supported by the "Data model", REQUIREMENTS.md ("a copy is preferred") and P29.

## 4. Requirements without a test; gaps of the trace

- **Still unproven by gate.py:** PLAT-07 and DATA-04 (no task of this wave owns them, as the author says). MOD-03, MOD-04, MOD-05, FIELD-01, FIELD-02, FIELD-03 and FIELD-08 belong to the format task.
- **MOD-02b:** it is named, but the test does not prove that a value's cell belongs to the run's unit (S2).
- **CHK-14 and CHK-37:** proven for the run tables on every connection. They are not proven for what a closed run points to with foreign keys off (M2), nor for the cell and unit attributes (S1).
- **Gaps of the trace that touch the lens:**
  - G25 (do past records keep their warnings and texts after an edit) is answered by the plan's frozen copy, but the frozen levels are optional today (M3).
  - G17 (where the number of cells lives: the unit) is not frozen in the run (S1).
  - G36 and R2 (cells of a past checklist) are open; the schema does not decide them, which is correct.

## 5. What I did not review

- The rest of `lib/data/db/drift_local_database.dart` and `lib/data/db/local_database.dart`: error mapping, the reads other than warningsOf.
- `open_local_database.dart` beyond its pragmas, and `app_database.dart`.
- `test/data/db/local_database_test.dart` beyond the test names and one test.
- `pubspec.lock`.
- The format task.
- The device timing, which is not run.

## 6. Questions for Arnaud

None.